using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetAirportRp : BaseListRp
    {

        [DataMember]
        public List<SetAirportResult> wLst { get; set; }
    }
}