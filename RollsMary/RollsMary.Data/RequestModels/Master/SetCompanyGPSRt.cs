using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetCompanyGPSRt : BaseListRt {

        [DataMember]
        public List<SetCompanyGPSResult> pLst { get; set; }

    }
}