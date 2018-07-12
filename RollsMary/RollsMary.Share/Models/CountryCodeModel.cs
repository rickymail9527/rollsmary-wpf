namespace RollsMary.Share.Models {

    public class CountryCodeModel {

        public string wCNameAndDialCode {
            get { return string.Format("{0} (+{1})", wCName, wDialCode); }
        }

        public string wCountryCode { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public int wDialCode { get; set; }

        public string wCountryCodeAndDialCode {
            get {
                return string.Format("{0},{1}", wCountryCode, wDialCode);
            }
            set {
                if (value != null) {
                    string[] _strLst = value.Split(',');
                    if (_strLst.Length == 2) {
                        wCountryCode = _strLst[0];
                        int _tempDialCode = 0;
                        if (int.TryParse(_strLst[1], out _tempDialCode)) {
                            wDialCode = _tempDialCode;
                        }
                    }
                }
            }
        }
    }
}