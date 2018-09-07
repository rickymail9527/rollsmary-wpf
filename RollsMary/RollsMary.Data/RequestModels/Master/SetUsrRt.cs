using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetUsrRt : BaseRt {

        [DataMember]
        public List<GetUsr_ByRowIDResult> pUsrData { get; set; }

        [DataMember]
        public bool pUpdateUser { get; set; }
    }
}