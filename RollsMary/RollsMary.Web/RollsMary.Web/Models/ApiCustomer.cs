using System;

namespace RollsMary.Web.Models {
    public partial class ApiCustomer {
        public string wOrigAgentCodeIn { get; set; }
        public string wOrigAgentCode { get; set; }
    }

    public partial class ApiCustomer:ApiBaseAgent {
        public string wCustCName { get; set; }
        public string wCustEName { get; set; }
        public string wNickName { get; set; }
        public string wFeatureRemark { get; set; }
        public string wLikeRemark { get; set; }
        public string wAddress { get; set; }
        public string wOccupation { get; set; }
        public string wPost { get; set; }
        public string wSex { get; set; }
        public DateTime? wBirthDate { get; set; }
        public string wIDType { get; set; }
        public string wIDNationality { get; set; }
        public string wStatus { get; set; }
        public string wType { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wIDNo { get; set; }
        public string wEliteCodeIn { get; set; }
        public string wGroup { get; set; }
    }


}
