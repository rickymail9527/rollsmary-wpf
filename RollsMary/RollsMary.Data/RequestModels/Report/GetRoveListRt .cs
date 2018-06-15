using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetRoveListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsBlacklist { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pFDate { get; set; }

        [DataMember]
        public DateTime? pTDate { get; set; }
        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pCountry { get; set; }

        [DataMember]
        public string pSourceOfFund { get; set; }

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}