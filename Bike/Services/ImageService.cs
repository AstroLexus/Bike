using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace VeloDrive.Services
{
    /// <summary>
    /// Загрузка, сохранение (с ограничением размера) и удаление фотографий товаров.
    /// Фото хранятся в папке Images рядом с приложением, в БД записывается относительный путь.
    /// </summary>
    public static class ImageService
    {
        public const string ImagesFolderName = "Images";
        public const string PlaceholderFileName = "picture.png";
        public const int MaxWidth = 300;
        public const int MaxHeight = 200;

        private static string ImagesDirectory
        {
            get
            {
                return Path.Combine(
                    AppDomain.CurrentDomain.BaseDirectory,
                    "Images"
                );
            }
        }

        /// <summary>
        /// Загружает фото по относительному пути; если файла нет — возвращает заглушку picture.png.
        /// </summary>
        public static ImageSource Load(string relativePath)
        {
            string fullPath = ResolveFullPath(relativePath);

            if (fullPath == null || !File.Exists(fullPath))
            {
                fullPath = Path.Combine(ImagesDirectory, PlaceholderFileName);
            }

            try
            {
                return LoadBitmap(fullPath);
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Не удалось загрузить изображение " + fullPath + ": " + ex.Message);
                return null;
            }
        }

        /// <summary>
        /// Загружает изображение из произвольного файла (предпросмотр перед сохранением).
        /// Бросает исключение, если файл не является изображением.
        /// </summary>
        public static ImageSource LoadFile(string fullPath)
        {
            return LoadBitmap(fullPath);
        }

        /// <summary>
        /// Уменьшает изображение до размера не более 300x200 (с сохранением пропорций),
        /// сохраняет в папку Images и возвращает относительный путь для записи в БД.
        /// </summary>
        public static string SaveResized(string sourceFilePath)
        {
            BitmapImage source = LoadBitmap(sourceFilePath);

            double scaleX = (double)MaxWidth / source.PixelWidth;
            double scaleY = (double)MaxHeight / source.PixelHeight;
            double scale = Math.Min(1.0, Math.Min(scaleX, scaleY));

            TransformedBitmap scaled = new TransformedBitmap(source, new ScaleTransform(scale, scale));
            PngBitmapEncoder encoder = new PngBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(scaled));

            Directory.CreateDirectory(ImagesDirectory);
            string fileName = "product_" + Guid.NewGuid().ToString("N") + ".png";

            using (FileStream stream = new FileStream(Path.Combine(ImagesDirectory, fileName), FileMode.Create))
            {
                encoder.Save(stream);
            }

            return ImagesFolderName + "/" + fileName;
        }

        /// <summary>
        /// Удаляет файл фото из папки приложения. Заглушка и пустой путь игнорируются.
        /// </summary>
        public static void Delete(string relativePath)
        {
            string fullPath = ResolveFullPath(relativePath);

            if (fullPath == null || Path.GetFileName(fullPath) == PlaceholderFileName)
            {
                return;
            }

            try
            {
                if (File.Exists(fullPath))
                {
                    File.Delete(fullPath);
                }
            }
            catch (IOException ex)
            {
                // Файл не критичен для целостности БД, поэтому ошибка только пишется в отладочный вывод
                Debug.WriteLine("Не удалось удалить файл " + fullPath + ": " + ex.Message);
            }
        }

        private static string ResolveFullPath(string relativePath)
        {
            if (string.IsNullOrWhiteSpace(relativePath))
            {
                return null;
            }

            string normalized = relativePath.Replace('/', Path.DirectorySeparatorChar);
            return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, normalized);
        }

        /// <summary>
        /// OnLoad читает файл целиком и сразу отпускает его, иначе файл остаётся заблокированным
        /// и его нельзя будет удалить при замене фото.
        /// </summary>
        private static BitmapImage LoadBitmap(string fullPath)
        {
            BitmapImage bitmap = new BitmapImage();
            bitmap.BeginInit();
            bitmap.CacheOption = BitmapCacheOption.OnLoad;
            bitmap.CreateOptions = BitmapCreateOptions.IgnoreImageCache;
            bitmap.UriSource = new Uri(fullPath, UriKind.Absolute);
            bitmap.EndInit();
            bitmap.Freeze();
            return bitmap;
        }
    }
}
