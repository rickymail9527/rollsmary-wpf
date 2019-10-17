using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetUsrSMSTelRt : BaseRt {

        [DataMember]
        public List<GetUsrSMSTel_ByCompNo_ManageResult> pData { get; set; }

        [DataMember]
        public int pDateCount { get; set; }
    }
}