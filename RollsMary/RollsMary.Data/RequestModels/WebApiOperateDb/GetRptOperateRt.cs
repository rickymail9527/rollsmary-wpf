using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {

    [DataContract]
    public class GetRptOperateRt {
        [DataMember]
        public string pGameSite { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pInFDate { get; set; }

        [DataMember]
        public DateTime? pInTDate { get; set; }

        [DataMember]
        public DateTime? pOutFDate { get; set; }

        [DataMember]
        public DateTime? pOutTDate { get; set; }


        [DataMember]
        public string pRefNo { get; set; }
    }
}
