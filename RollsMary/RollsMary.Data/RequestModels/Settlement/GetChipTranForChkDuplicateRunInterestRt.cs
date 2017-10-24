using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetChipTranForChkDuplicateRunInterestRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pBatchNo { get; set; }
    }
}