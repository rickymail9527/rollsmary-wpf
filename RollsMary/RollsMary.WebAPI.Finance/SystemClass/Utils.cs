using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;
using System.Security.Cryptography;

namespace RollsMary.WebAPI.Finance {
    public static class Utils {
        public static string SHA1(string code) {
            string _salt = Lang.wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            return _hash.Encrypt(code);
        }

        public static string GetMD5Hash(string input) {
            MD5CryptoServiceProvider _md5 = new MD5CryptoServiceProvider();
            byte[] _bs = System.Text.Encoding.UTF8.GetBytes(input);
            _bs = _md5.ComputeHash(_bs);
            System.Text.StringBuilder s = new System.Text.StringBuilder();
            foreach (byte b in _bs) {
                s.Append(b.ToString("x2").ToLower());
            }
            string _ret = s.ToString();
            return _ret;
        }
    }
}
