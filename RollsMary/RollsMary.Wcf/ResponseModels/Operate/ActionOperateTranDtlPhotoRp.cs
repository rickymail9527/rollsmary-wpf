using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {

    [DataContract]
    public class ActionOperateTranDtlPhotoRp : BaseRp {

        [DataMember]
        public bool IsSuccess { get; set; }
    }
}