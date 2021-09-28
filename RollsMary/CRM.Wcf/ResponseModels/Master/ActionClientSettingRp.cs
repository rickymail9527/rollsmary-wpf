using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class ActionClientSettingRp : BaseRp {
        [DataMember]
        public List<ActionClientSettingsResult> wLst { get; set; }

        [DataMember]
        public long wPersonRowID { get; set; }
    }
}