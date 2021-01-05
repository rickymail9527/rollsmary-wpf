using System;

namespace RollsMary.Share.Models {

    public class UpdateStatusModel {
        public string agent_code_in { get; set; }
        public string status { get; set; }
        public string pwd { get; set; }
        public string guid { get; set; }
        public string tel_ext { get; set; }
        public string type { get; set; }
        public DateTime datetime { get; set; }
        public string license_key { get; set; }
        public int duration { get; set; }

        public PushDataDBModel GetInsertData() {
            return new PushDataDBModel() {
                RowID = 0, wType = "CISCO"//, wTarget = tel_ext, wValue = country_code + '-' + tel_no
            };
        }
    }
}