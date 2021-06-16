using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignGameSiteRt : BaseListRt {

        [DataMember]
        public List<GetForeignGameSiteResult> pData { get; set; }
    }
}