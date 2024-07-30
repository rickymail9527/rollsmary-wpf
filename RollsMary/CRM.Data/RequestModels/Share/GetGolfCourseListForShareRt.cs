using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetGolfCourseListForShareRt : BaseListRt {
        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public string pwCode { get; set; }
    }
}
