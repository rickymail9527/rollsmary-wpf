using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerCardCodeRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public List<UsingCardCode> pUsingCardCodeXML { get; set; }
    }



    public class UsingCardCode {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public int CardCode { get; set; }

        [DataMember]
        public long RowID { get; set; }

    }
}