using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetActionCodeCountForGenRt {

        [DataMember]
        public string pActionCode { get; set; }
    }
}