using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleItemDrinkSetRt : BaseListRt {

        [DataMember]
        public List<SettleItemDrinkEx> pData { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }

    [DataContract]
    public class SettleItemDrinkEx {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string wPeriodCodeIn { get; set; }

        [DataMember]
        public string wType { get; set; }

        [DataMember]
        public int? wDrinkPeriod { get; set; }

        [DataMember]
        public char? wDrinkStatus { get; set; }
    }
}