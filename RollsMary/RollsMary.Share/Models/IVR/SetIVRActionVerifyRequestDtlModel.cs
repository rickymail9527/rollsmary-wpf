using System.Runtime.Serialization;
namespace RollsMary.Share.Models {
    [DataContract]
    public class SetIVRActionVerifyRequestDtlModel {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public long wIVRActionVerifyRequestRid { get; set; }

        [DataMember]
        public int wSeqNo { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wActionType { get; set; }

        [DataMember]
        public string wCurrCode { get; set; }

        [DataMember]
        public decimal wAmount { get; set; }

        [DataMember]
        public decimal wRatio { get; set; }

        [DataMember]
        public string wTranGuid { get; set; }

        [DataMember]
        public string wSourceCurrCode { get; set; }

        [DataMember]
        public decimal wSourceAmount { get; set; }

        [DataMember]
        public string RecordState { get; set; }
    }
}
