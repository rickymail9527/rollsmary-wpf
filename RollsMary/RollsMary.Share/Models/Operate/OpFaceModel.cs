using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models.Operate {
    [DataContract]
    public class OpFaceModel  {
        [DataMember]
        public string Gender { get; set; }
        [DataMember]
        public string Age { get; set; }
        //[DataMember]
        //public System.Windows.Int32Rect UIRect {
        //    get {
        //        return new System.Windows.Int32Rect(Left, Top, Width, Height);
        //    }
        //}
        [DataMember]
        public byte[] ImageArray { get; set; }
        [DataMember]
        public string FaceId { get; set; }
        [DataMember]
        public string PersonName { get; set; }
        [DataMember]
        public int Height { get; set; }
        [DataMember]
        public int Left { get; set; }
        [DataMember]
        public int Top { get; set; }
        [DataMember]
        public int Width { get; set; }
        [DataMember]
        public string FacialHair { get; set; }
        [DataMember]
        public string IsSmiling { get; set; }
    }
}
