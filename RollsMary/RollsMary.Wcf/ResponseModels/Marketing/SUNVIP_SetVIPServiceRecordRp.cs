using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class SUNVIP_SetVIPServiceRecordRp : BaseRp {
        [DataMember]
        public SUNVIP_SetVIPServiceRecordResult wData { get; set; }

    }
}