
using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerAgentRollSendSMSResultRt {
        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public int? CompNo { get; set; }

        [DataMember]
        public string SMSType { get; set; }


        [DataMember]
        public long? ReferRID { get; set; }

        [DataMember]
        public string UUID { get; set; }

        [DataMember]
        public string JsonRequest { get; set; }

        [DataMember]
        public string JsonContent { get; set; }

        [DataMember]
        public string RecStatus { get; set; }

        [DataMember]
        public DateTime? CrtDT { get; set; }

        [DataMember]
        public long? CrtBy { get; set; }

        [DataMember]
        public DateTime? UpdDT { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }

        [DataMember]
        public string Response { get; set; }

        [DataMember]
        public int? Priority { get; set; }

        [DataMember]
        public DateTime? ActionDT { get; set; }


    }
}
