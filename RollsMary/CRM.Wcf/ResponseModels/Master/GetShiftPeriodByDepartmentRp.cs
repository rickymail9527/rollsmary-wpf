using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetShiftPeriodByDepartmentRp : BaseListRp {

        [DataMember]
        public List<GetShiftPeriodByDepartmentResult> wLst { get; set; }
    }
}