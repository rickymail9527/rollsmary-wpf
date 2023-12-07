using System.Collections.Generic;

namespace RollsMary.Share.Models {
    public class GetApiLookUpResponseModel {
        public List<ApiLookUpResponseModel> result { get; set; }

        public int code { get; set; }

        public string message { get; set; }

        public string detail { get; set; }
    }

    public class ApiLookUpResponseModel {
        public string agent_codein { get; set; }

        public string tel_code { get; set; }

        public string tel { get; set; }

        public string exten { get; set; }

        public string status { get; set; }

        public int code { get; set; }

        public string message { get; set; }
    }
}
