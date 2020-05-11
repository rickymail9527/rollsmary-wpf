using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class SetSwitchCompShiftRp : BaseRp {

        [DataMember]
        public SetSwitchCompShiftResult wData { get; set; }
    }
}