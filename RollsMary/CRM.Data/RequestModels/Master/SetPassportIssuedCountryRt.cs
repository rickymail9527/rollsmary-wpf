using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetPassportIssuedCountryRt : BaseListRt {

        [DataMember]
        public List<SetPassportIssuedCountryResult> pLst { get; set; }
        

    }
}