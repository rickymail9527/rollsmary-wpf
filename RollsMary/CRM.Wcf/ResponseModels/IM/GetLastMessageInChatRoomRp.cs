using CRM.Data.DataContext.IMChatDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetLastMessageInChatRoomRp : BaseRp {
        [DataMember]
        public ofMessageArchive wResult { get; set; }
    }
}