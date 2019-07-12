using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetDocumentRp : BaseListRp {

        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}