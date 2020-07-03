using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetDepartmentRt : BaseRt {

        [DataMember]
        public List<GetDepartment_ByRowIDResult> pData { get; set; }
    }
}