using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class SetBPlaySettleItemSetRt : BaseListRt {
        [DataMember]
        public List<GetBPlaySettleItemSetResult> pData { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
