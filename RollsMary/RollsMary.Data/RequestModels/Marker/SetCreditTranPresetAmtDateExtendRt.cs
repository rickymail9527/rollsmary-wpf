using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetCreditTranPresetAmtDateExtendRt : BaseListRt {

        [DataMember]
        public List<GetCreditTranPresetByRowIDResult> pData { get; set; }

    }
}