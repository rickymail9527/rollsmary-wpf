using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class UpdateRollTranDtlOperateRt : BaseListRt {

        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pRollTranTranNo { get; set; }

        [DataMember]
        public string pCardCode { get; set; }

        [DataMember]
        public string pOperateRefNo { get; set; }

        [DataMember]
        public string pForeignRefNo { get; set; }

        [DataMember]
        public string pBPlayRefNo { get; set; }

        [DataMember]
        public string pOperateDtlRowID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public string pSkipChecking { get; set; }

        [DataMember]
        public decimal pTableCheckOut { get; set; }
        [DataMember]
        public decimal pTips { get; set; }
        [DataMember]
        public decimal pWinLoss { get; set; }
    }
}