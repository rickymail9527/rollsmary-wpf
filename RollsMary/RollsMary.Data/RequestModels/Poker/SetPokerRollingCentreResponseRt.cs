using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerRollingCentreResponseRt : BaseListRt {

        [DataMember]
        public string BatchGuid { get; set; }

        [DataMember]
        public string UUID { get; set; }

        [DataMember]
        public string RecType { get; set; }

        [DataMember]
        public decimal Amount { get; set; }

        [DataMember]
        public string IsCheckOut { get; set; }

        [DataMember]
        public long UpdBy { get; set; }
    }


}
