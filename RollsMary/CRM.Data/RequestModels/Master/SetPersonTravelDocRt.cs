using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetPersonTravelDocRt : BaseListRt
    {

        [DataMember]
        public List<SetPersonTravelDocResult> pLst { get; set; }


    }
}