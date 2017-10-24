namespace RollsMary.Share.Models {

    public class CountryCodeModel {

        public string wCNameAndDialCode {
            get { return string.Format("{0} (+{1})", wCName, wDialCode); }
        }

        public string wCountryCode { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public int wDialCode { get; set; }
    }
}