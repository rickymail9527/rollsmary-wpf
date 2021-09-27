using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerAgentRollRt : BaseListRt {

        [DataMember]
        public List<SetPokerAgentRollItem> pLst { get; set; }

    }

    public class SetPokerAgentRollItem : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string AuthAgentCodeIn { get; set; }

        [DataMember]
        public int? CompNo { get; set; }

        [DataMember]
        public string CageCodeIn { get; set; }

        [DataMember]
        public string CurrCode { get; set; }

        [DataMember]
        public string ChipCode { get; set; }

        [DataMember]
        public decimal? FxRate { get; set; }

        [DataMember]
        public decimal? CapitalAmt { get; set; }

        [DataMember]
        public decimal? ChipAmt { get; set; }

        [DataMember]
        public decimal? TableChipAmt { get; set; }

        [DataMember]
        public decimal? WinLossAmt { get; set; }

        [DataMember]
        public DateTime? StartDT { get; set; }

        [DataMember]
        public DateTime? EndDT { get; set; }

        [DataMember]
        public string SysRemark { get; set; }

        [DataMember]
        public string SMSRemark { get; set; }

        [DataMember]
        public char? RecStatus { get; set; }

        [DataMember]
        public string RecStage { get; set; }

        [DataMember]
        public decimal? CompCommRate { get; set; }

        [DataMember]
        public decimal? AgentCommRate { get; set; }

        [DataMember]
        public char? IsOwner { get; set; }

        [DataMember]
        public long? CrtBy { get; set; }

        [DataMember]
        public DateTime? CrtTimestamp { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }

        [DataMember]
        public DateTime? UpdDT { get; set; }

        [DataMember]
        public string RollingCentreBatchGuid { get; set; }

        [DataMember]
        public string RollingCentreRefNo { get; set; }

        [DataMember]
        public char? HasSendSMS { get; set; }

        [DataMember]
        public string RecordState { get; set; }
    }
}
