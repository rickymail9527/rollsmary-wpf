using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterBalRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public System.DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pCounter { get; set; }

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public decimal? pNNChip_Cur { get; set; }

        [DataMember]
        public decimal? pNNChip_Safes { get; set; }

        [DataMember]
        public decimal? pCChip_Cur { get; set; }

        [DataMember]
        public decimal? pCChip_Safes { get; set; }

        [DataMember]
        public decimal? pCompCapital { get; set; }

        [DataMember]
        public decimal? pCompCapital_Lend { get; set; }

        [DataMember]
        public decimal? pStoreChip_Lend { get; set; }

        [DataMember]
        public decimal? pCash { get; set; }

        [DataMember]
        public decimal? pCheque { get; set; }

        [DataMember]
        public decimal? pIOU { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}