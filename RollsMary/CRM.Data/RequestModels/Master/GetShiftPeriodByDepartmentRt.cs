using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShiftPeriodByDepartmentRt : BaseListRt
    {
        [DataMember]
        public string pwDepartment { get; set; }
    }
}
