using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetExpenseOsCreditByCardRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCardNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pExpDatetime { get; set; }

        [DataMember]
        public string pExpType { get; set; }

        [DataMember]
        public decimal? pExpense { get; set; }

        [DataMember]
        public decimal? pRemainCredit { get; set; }
    }
}