using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class SetCasinoCardRp : BaseListRp {

        [DataMember]
        public List<SetCasinoCardResult> wLst { get; set; }
    }
}