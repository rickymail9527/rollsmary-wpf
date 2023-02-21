using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetShowDetailsRp : BaseListRp {

        [DataMember]
        public long pShowId { get; set; }
        [DataMember]
        public List<SetShowDetailsResult> wLst { get; set; }
    }
}