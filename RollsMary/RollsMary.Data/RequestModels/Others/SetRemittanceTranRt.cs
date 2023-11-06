using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetRemittanceTranRt : BaseRt {

        [DataMember]
        public List<GetRemittanceTran_ByRowIDResult> pData { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
    }
}