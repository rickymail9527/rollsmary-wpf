using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class DeleteFacePhotoRt : Share.Models.BaseRt {
        [DataMember]
        public Guid? pFaceGroupGuid { get; set; }
        [DataMember]
        public Guid? pFileDataStreamID { get; set; }


    }
}
