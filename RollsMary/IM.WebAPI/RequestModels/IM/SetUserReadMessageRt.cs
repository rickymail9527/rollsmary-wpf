using IM.WebAPI.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class SetUserReadMessageRt : BaseRt {

        [DataMember]
        public List<ofUserReadMessage> pLst { get; set; }
    }
}
