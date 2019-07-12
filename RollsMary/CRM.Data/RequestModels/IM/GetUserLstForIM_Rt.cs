using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetUserLstForIM_Rt : BaseListRt {
        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }

    }
}
