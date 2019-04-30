using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetCompanyCoverageRt : BaseListRt {

        [DataMember]
        public int pTestMode { get; set; }

        [DataMember]
        public List<GetCompanyCoverageResult> pData { get; set; }


    }

}