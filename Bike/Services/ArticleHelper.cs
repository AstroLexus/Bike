using System.Collections.Generic;
using System.Text;

namespace VeloDrive.Services
{
    /// <summary>
    /// Приведение артикулов к единому виду: в исходных данных встречаются
    /// кириллические буквы, внешне неотличимые от латинских (например, «А112Т4»).
    /// </summary>
    public static class ArticleHelper
    {
        private static readonly Dictionary<char, char> CyrillicToLatin = new Dictionary<char, char>
        {
            { 'А', 'A' }, { 'В', 'B' }, { 'Е', 'E' }, { 'К', 'K' }, { 'М', 'M' },
            { 'Н', 'H' }, { 'О', 'O' }, { 'Р', 'P' }, { 'С', 'C' }, { 'Т', 'T' }, { 'Х', 'X' }
        };

        public static string Normalize(string article)
        {
            if (string.IsNullOrWhiteSpace(article))
            {
                return string.Empty;
            }

            StringBuilder builder = new StringBuilder();

            foreach (char symbol in article.Trim().ToUpperInvariant())
            {
                char latin;
                builder.Append(CyrillicToLatin.TryGetValue(symbol, out latin) ? latin : symbol);
            }

            return builder.ToString();
        }
    }
}
