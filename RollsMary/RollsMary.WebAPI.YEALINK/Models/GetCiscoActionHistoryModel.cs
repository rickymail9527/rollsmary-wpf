using System;

namespace RollsMary.WebAPI.YEALINK.Models {

    public class GetYeaLinkActionHistoryModel {
        private int __page_size = 9999;
        private int __page_num = 1;

        public string agent_code { get; set; }
        public string tel_ext_in { get; set; }
        public string is_success { get; set; }
        public DateTime date_from { get; set; }
        public DateTime date_to { get; set; }
        public string license_key { get; set; }
        public int page_size { get { return __page_size; } set { __page_size = value; } }
        public int page_num { get { return __page_num; } set { __page_num = value; } }
    }
}