using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetOfflineInfoRp : BaseListRp {
        [DataMember]
        public List<SetOfflineInfoResult> wLst { get; set; }

        [DataMember]
        public long? wOfflineTranRID { get; set; }

        [DataMember]
        public int? wOfflineTranMaxSeq { get; set; }
    }
}