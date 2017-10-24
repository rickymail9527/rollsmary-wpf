namespace RollsMary.Share.Models {
    public class ApiWsOpBaseModel {
        public ApiWsOpBaseModel() {
            pVersion = "V1.0.01";
        }

        public string pVersion { get; set; }

        public string pApiFrom { get; set; }

        public long? pImportRid { get; set; }

        public string pImportKey { get; set; }
    }
}
