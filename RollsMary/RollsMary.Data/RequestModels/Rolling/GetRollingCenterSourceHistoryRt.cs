using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCenterSourceHistoryRt : BaseListRt {
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pType { get; set; }


        [DataMember]
        public string pRefNo { get; set; }





    }
}
