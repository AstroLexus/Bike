using System.Linq;
using VeloDrive.Models;
using Bike.Data;
namespace VeloDrive.Data
{
    public static class UserRepository
    {
        public static User Authenticate(string login, string password)
        {
            var account = Core.Context.UserAccount.Include("Role").FirstOrDefault(x => x.Login == login && x.Password == password);
            return account == null ? null : new User { UserAccountId=account.UserAccountId, FullName=account.FullName, RoleName=account.Role.RoleName };
        }
    }
}
