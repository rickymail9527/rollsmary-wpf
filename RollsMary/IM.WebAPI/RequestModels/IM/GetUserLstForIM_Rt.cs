using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetUserLstForIM_Rt : BaseRt {
        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }

    }
}
