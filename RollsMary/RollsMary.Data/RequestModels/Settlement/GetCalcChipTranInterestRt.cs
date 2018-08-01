using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCalcChipTranInterestRt : BaseListRt {

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pConfirmUpdate { get; set; }

        [DataMember]
        public string pGenerateData { get; set; }

        [DataMember]
        public int pRowCompNo { get; set; }

        [DataMember]
        public string pRowCageCodeIn { get; set; }


        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pBatchNo { get; set; }
    }
}