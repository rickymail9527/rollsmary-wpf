using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetEditableLookUpItemRp : BaseListRp {

        [DataMember]
        public List<GetEditableLookUpItemResult> wLst { get; set; }
    }
}