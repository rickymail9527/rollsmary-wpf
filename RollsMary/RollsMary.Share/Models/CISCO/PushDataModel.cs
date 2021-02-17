namespace RollsMary.Share.Models {

    public class PushDataModel {
        public string tel_ext { get; set; }
        public string country_code { get; set; }
        public string tel_no { get; set; }
        public string display_type { get; set; }
        public string license_key { get; set; }
        public string guid { get; set; }
        //public string agent_code_in { get; set; }

        public PushDataDBModel GetInsertData() {
            return new PushDataDBModel() {
                RowID = 0, wType = "CISCO", wTarget = tel_ext, wValue = "CALLER_DISPLAY" + "|" + guid + "|" + country_code + '-' + tel_no, wKey = guid
            };
        }
    }

    public class PushDataDBModel {
        public long RowID { get; set; }
        public string wKey { get; set; }
        public string wTarget { get; set; }
        public string wValue { get; set; }
        public string wType { get; set; }
        public string wDetails { get; set; }
        public string wStatusCode { get; set; }
    }
}