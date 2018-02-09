using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetCasinoCardRt : BaseListRt {

        [DataMember]
        public List<SetCasinoCardResult> pLst { get; set; }

    }
}
