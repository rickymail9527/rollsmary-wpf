using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class PreviewEnlargedImageMessage : MessageBase {
        public string pImgType { get; set; }
        public bool pIDCopyExpiry { get; set; }
        public bool pAppFormExpiry { get; set; }
        public bool pPassportExpiry { get; set; }
        public bool pPhotoExpiry { get; set; }
        public bool pSignatureExpiry { get; set; }
    }
}