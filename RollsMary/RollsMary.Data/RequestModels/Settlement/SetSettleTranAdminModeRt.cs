using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleTranAdminModeRt : BaseRt {

        [DataMember]
        public List<SetSettleTranAdminModeResult> pData { get; set; }
        
    }
}