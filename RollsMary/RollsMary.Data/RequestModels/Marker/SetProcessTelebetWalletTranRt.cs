using RollsMary.Data.DataContext.SUNERP.MarkerContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    /// <summary>
    /// SUNERP 2018-11-14 R#52752  SCM V3 
    /// </summary>
    [DataContract]
    public class SetProcessTelebetWalletTranRt : BaseRt {
        [DataMember]
        public List<GetTelebetWalletTranByRowIDResult> pData { get; set; }
    }
}
