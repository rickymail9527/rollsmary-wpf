using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class SetCreditTranPresetAmtDateExtendRp : BaseListRp {
        [DataMember]
        public List<SetCreditTranPresetAmtDateExtendResult> wLst { get; set; }
    }
}