using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetProcessRollingCentreSpecialSetRp : BaseListRp {
        [DataMember]
        public SetProcessRollingCentreSpecialSetResult wResult { get; set; }
    }
}