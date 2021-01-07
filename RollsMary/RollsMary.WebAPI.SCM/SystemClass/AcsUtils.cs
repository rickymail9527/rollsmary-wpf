using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;

namespace RollsMary.WebAPI.SCM {
    public static class AcsUtils {
        public static string SHA1(string code) {
            string _salt = Lang.wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            return _hash.Encrypt(code);
        }
    }
}