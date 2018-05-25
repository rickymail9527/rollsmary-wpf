using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDContactNotesLstRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesLstResult> wLst { get; set; }


    }
}