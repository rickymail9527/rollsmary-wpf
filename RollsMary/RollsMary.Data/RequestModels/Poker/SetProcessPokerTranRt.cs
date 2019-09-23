using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetProcessPokerTranRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }


        [DataMember]
        public List<SetProcessPokerTranPokerItem> PokerTranPokerItemLst { get; set; }
        [DataMember]
        public List<SetProcessPokerTranPlayerItem> PokerTranPlayerItemLst { get; set; }

    }


    public class SetProcessPokerTranPokerItem {

        [DataMember]
        public long? PokerTranRID { get; set; }

        [DataMember]
        public string PokaiAppRID { get; set; }

        [DataMember]
        public string GameType { get; set; }

        [DataMember]
        public string CompetitionRID { get; set; }


        [DataMember]
        public string CageCodeIn { get; set; }

        [DataMember]
        public long? TableRID { get; set; }

        [DataMember]
        public string CurrCode { get; set; }

        [DataMember]
        public DateTime? PokerDate { get; set; }

        [DataMember]
        public DateTime? StartDT { get; set; }

        [DataMember]
        public DateTime? EndDT { get; set; }

        [DataMember]
        public decimal? BigBlind { get; set; }

        [DataMember]
        public decimal? SmallBlind { get; set; }

        [DataMember]
        public decimal? MinCapital { get; set; }

        [DataMember]
        public decimal? EntryFee { get; set; }

        [DataMember]
        public string RecStatus { get; set; }

        [DataMember]
        public string RecStage { get; set; }

        [DataMember]
        public int? MinPlayer { get; set; }

        [DataMember]
        public int? MaxPlayer { get; set; }

        [DataMember]
        public string PrivacyJoin { get; set; }

        [DataMember]
        public string PrivacyView { get; set; }

        [DataMember]
        public DateTime? CrtTimestamp { get; set; }

        [DataMember]
        public DateTime? UpdDT { get; set; }


    }

    public class SetProcessPokerTranPlayerItem {

        [DataMember]
        public long? PokerTranRID { get; set; }




        [DataMember]
        public string AgentCodeIn { get; set; }


        public DateTime? StartDT { get; set; }

        [DataMember]
        public DateTime? EndDT { get; set; }

        [DataMember]
        public string RecStatus { get; set; }

        [DataMember]
        public string RecStage { get; set; }

        [DataMember]
        public string IsOwner { get; set; }

        [DataMember]
        public DateTime? CrtTimestamp { get; set; }

        [DataMember]
        public DateTime? UpdDT { get; set; }


    }
}
