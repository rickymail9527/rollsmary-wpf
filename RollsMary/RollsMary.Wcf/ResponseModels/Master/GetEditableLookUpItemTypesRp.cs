using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetEditableLookUpItemTypesRp : BaseListRp {

        [DataMember]
        public List<GetEditableLookUpItemTypesResult> wLst { get; set; }
    }
}