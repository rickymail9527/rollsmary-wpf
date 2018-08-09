using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetCasinoCardRp : BaseListRp {

        [DataMember]
        public List<GetCasinoCardResult> wLst { get; set; }
    }
}