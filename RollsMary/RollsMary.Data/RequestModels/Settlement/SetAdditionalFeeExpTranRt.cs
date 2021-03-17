using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetAdditionalFeeExpTranRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustName { get; set; }

        [DataMember]
        public System.DateTime pExpenseDateTime { get; set; }

        [DataMember]
        public System.DateTime pInvoiceDatetime { get; set; }

        [DataMember]
        public string pCurrency { get; set; }

        [DataMember]
        public string pExpDesc { get; set; }

        [DataMember]
        public decimal pAmount { get; set; }

        [DataMember]
        public string pExtUpdBy { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAuthorizerName { get; set; }

    }
}