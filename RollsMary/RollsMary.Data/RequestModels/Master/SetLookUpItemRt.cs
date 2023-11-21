using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetLookUpItemRt : BaseRt {

        [DataMember]
        public List<GetLookUpItemByRowIDResult> pData { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}