using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetPokerTranRt : BaseListRt {


        [DataMember]
        public List<setPokerTranItem> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }


    }

    public class setPokerTranItem {

        [DataMember]
        public long RowID { get; set; }


        [DataMember]
        public string RefNo { get; set; }

        [DataMember]
        public string PokaiAppRID { get; set; }

        [DataMember]
        public string GameType { get; set; }

        [DataMember]
        public string CompetitionRID { get; set; }

        [DataMember]
        public int CompNo { get; set; }

        [DataMember]
        public string CageCodeIn { get; set; }

        [DataMember]
        public long TableRID { get; set; }

        [DataMember]
        public string TableType { get; set; }

        [DataMember]
        public string CurrCode { get; set; }

        [DataMember]
        public DateTime PokerDate { get; set; }

        [DataMember]
        public DateTime StartDT { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> EndDT { get; set; }

        [DataMember]
        public decimal BigBlind { get; set; }

        [DataMember]
        public decimal SmallBlind { get; set; }

        [DataMember]
        public decimal MinCapital { get; set; }

        [DataMember]
        public decimal EntryFee { get; set; }

        [DataMember]
        public char RecStatus { get; set; }

        [DataMember]
        public string RecStage { get; set; }

        [DataMember]
        public int MinPlayer { get; set; }

        [DataMember]
        public int MaxPlayer { get; set; }

        [DataMember]
        public string PrivacyJoin { get; set; }

        [DataMember]
        public string PrivacyView { get; set; }

        [DataMember]
        public string Remark { get; set; }

        [DataMember]
        public long CrtBy { get; set; }

        [DataMember]
        public DateTime CrtTimestamp { get; set; }

        [DataMember]
        public long UpdBy { get; set; }

        [DataMember]
        public DateTime UpdDT { get; set; }

        [DataMember]
        public Char RecordState { get; set; }


    }

}
