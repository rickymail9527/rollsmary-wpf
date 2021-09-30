using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetTranPlayTypeInfoRt : BaseRt {
        [DataMember]
        public List<GetTelebetTranPlayTypeInfoListResult> pData { get; set; }

        [DataMember]
        public bool pIsCallOperationMonitorTableApi { get; set; }
    }
}
