using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    /// <summary>
    /// Menu:轉碼->櫃數表V2--> 金額  Get/Save
    /// Wcf.QuerySP.cs->GetCounterBalV2
    /// </summary>
    [DataContract]
    public class SetCounterBalV3Rt : BaseRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        /// <summary>
        /// ONly取得yyyy-MM-dd,不帶Time
        /// </summary>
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

        [DataMember]
        public string pShowType { get; set; }

        [DataMember]
        public string pCounterChipCode { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }
}