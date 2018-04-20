using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetCreditTranPresetRt : BaseListRt {

        [DataMember]
        public List<GetCreditTranPresetByRowIDResult> pData { get; set; }
        
    }
}