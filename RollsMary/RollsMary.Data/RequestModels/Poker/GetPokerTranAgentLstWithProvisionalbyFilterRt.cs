using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstWithProvisionalbyFilterRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }


        [DataMember]
        public string pTranAgentRecStatus { get; set; }



        [DataMember]
        public int pCompNo { get; set; }


        [DataMember]
        public DateTime? pFromDate { get; set; }


        [DataMember]
        public DateTime? pToDate { get; set; }


        [DataMember]
        public string pRecStage { get; set; }


        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pTableCodeIn { get; set; }

    }
}
