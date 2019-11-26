using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
    public class GetApiLookUpRequestModel {
        public string token { get; set; }

        public List<ApiLookUpRequestModel> data { get; set; }
    }

    public class ApiLookUpRequestModel {
        public string tel_code { get; set; }

        public string tel { get; set; }

        public string agent_codein { get; set; }
    }
}
