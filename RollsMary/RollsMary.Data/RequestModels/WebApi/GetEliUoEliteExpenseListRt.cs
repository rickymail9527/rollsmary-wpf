using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteExpenseListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pEliteCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pBonusPtType { get; set; }

        [DataMember]
        public string pExpType { get; set; }
    }
}