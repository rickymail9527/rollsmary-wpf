using System;
using System.Configuration;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Configuration;
using System.Web.Http;

namespace FaceProcess.WebAPI.Controllers.V1 {

    public class BaseController : ApiController {
        private string __privateKey = "<RSAKeyValue><Modulus>pw7Eh5TTVwbmc900EmpPyIZicRjGkYKFo+qMn/eRXs0SM6MWYzocytFEcIbl6Sb+rbNOEQUWRqF9XIX54mzdx1j/bd5thCmn8yjEbSMwEdHQxyjZT8s1RIZ4NYvvYwI9MAVJwu0awdSp4g7o5tL2snmGhJWXANXE6snN+UygZJc=</Modulus><Exponent>AQAB</Exponent><P>2zB3qgUePow6wJWfREogvIx+kn1DiqlFvog6FBQhBxnsLJHTetthCKdo9X3E+08n9uwCS9+wtSIQk/4oKn3HiQ==</P><Q>wx0FtbLEU1DeiLZkuS+QJnfxwdXkTBPojygUcb2CoGmRm6R45yVoHGROvvvTUad2srV/1b3U2SEYtqznt1GjHw==</Q><DP>RHBSvNySP/drFNzi+OCobhb0ImtIXpBR/Zbtg31xfpUigBwcSz0ahCg5hoV5rvpdQSUZ5nT26Oe1A3CVPAc/+Q==</DP><DQ>aC9wJBTgNqkBGzlh0WzvaUs1Ac8oB+O9k+vP9ug9/1A/2z9Y+/yCel6pmdu4fGqSvFykdUrXhFXi73CmjsH9+w==</DQ><InverseQ>gA8oFS9epeifli6SKLGAu6Cd5MQKDr5u8jRJ1H7s3gwVol3yCtRE1y1hOYF9j6wsFpiNOqDk6UNaF9T2y+qSmg==</InverseQ><D>M0WTB9Gjc2hIvnK7kpNSXUbxW6iw+OPIRGCuPEJtOV1TIsoBCv9A6vaDPM4KLh6rt3/6i7q19YOGyCjOYrHq9s6v4hHhiPDfbzLo78yFRwbDbDrZ2dVsLdXLdJop8xrTN2MLYCydEfhEYNdUphL2Xx5FORWDElUF++8bNex0quE=</D></RSAKeyValue>";
        public string SubscriptionKey = WebConfigurationManager.AppSettings["SubscriptionKey"];
        public string PersonGroupBaseStr = WebConfigurationManager.AppSettings["PersonGroupBaseStr"];
        public string PersonGroupNumberStr = WebConfigurationManager.AppSettings["PersonGroupNumberStr"];
        public const int MaxNumberOfPersonPerPersonGroup = 1000; //Max number per person group
        public const int MaxNumberOfConcurrentThread = 5;
        public const string PersonGroupNumberStringFormat = "0000";

        public int PersonGroupNumber {
            get {
                int _rtn = 0;

                if (!int.TryParse(PersonGroupNumberStr, out _rtn))
                    _rtn = 0;

                return _rtn;
            }
        }        

        public bool CheckIdentity() {
            string _identityStr = Request.Headers.Single(q => q.Key.ToLower() == "identity").Value.FirstOrDefault();
            if (string.IsNullOrEmpty(_identityStr))
                return false;

            byte[] _timeArray = Convert.FromBase64String(_identityStr);
            byte[] _decryptedArray;

            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                _rsa.FromXmlString(__privateKey);
                _decryptedArray = _rsa.Decrypt(_timeArray, false);
                string _timeStr = Encoding.Unicode.GetString(_decryptedArray);

                DateTime _time = DateTime.ParseExact(_timeStr, "yyyy-MM-dd HH:mm", System.Globalization.CultureInfo.InvariantCulture);

                return DateTime.UtcNow.AddMinutes(6) >= _time && DateTime.UtcNow.AddMinutes(-6) <= _time;
            }
        }

        public bool IncrementPersonGroupNumber() {
            int _targetVal = PersonGroupNumber + 1;
            return UpdateConfig("PersonGroupNumberStr", _targetVal.ToString());
        }

        private static bool IsUpdatingConfig = false;
        private bool UpdateConfig(string pKey, string pValue) {
            if (IsUpdatingConfig)
                return false;

            try {
                IsUpdatingConfig = true;
                Configuration config = WebConfigurationManager.OpenWebConfiguration(HttpContext.Current.Request.ApplicationPath);
                config.AppSettings.Settings.Remove(pKey);
                config.AppSettings.Settings.Add(pKey, pValue);
                config.Save();

                PersonGroupNumberStr = pValue.ToString();
            } catch (Exception _ex) {
                return false;
            }

            IsUpdatingConfig = false;

            return true;
        }
    }
}