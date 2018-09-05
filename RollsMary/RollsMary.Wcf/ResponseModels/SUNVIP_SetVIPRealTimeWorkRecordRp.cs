
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class SUNVIP_SetVIPRealTimeWorkRecordRp : BaseListRp {
        [DataMember]
        public SUNVIP_SetVIPRealTimeWorkRecordResult wData { get; set; }

    }
}