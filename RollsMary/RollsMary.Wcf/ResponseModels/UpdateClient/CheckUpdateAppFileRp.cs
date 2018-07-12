using System.Runtime.Serialization;
using System.Collections.Generic;
using System;
using System.IO;
using RollsMary.Share.Models;

namespace RollsMary.Wcf.ResponseModels.UpdateClient {

    [DataContract]
    public class CheckUpdateAppFileRp : BaseListRp {

        [DataMember]
        public Dictionary<string,byte[]> wLst { get; set; }

        [DataMember]
        public Dictionary<string, FileInfoModel> wFileDateTimeDict { get; set; }

        [DataMember]
        public Dictionary<string, FileInfo> wFileInfoDict { get; set; }
    }
}