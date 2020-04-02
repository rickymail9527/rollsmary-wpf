using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class UploadFileModel : ModelBase {
        public long RowID { get; set; }
        public string wRefRID { get; set; }
        public string wDesc { get; set; }

        public char _wStatus = 'A';
        public char wStatus { get { return _wStatus; } set { _wStatus = value; } }
        public string wFile { get; set; }
        public string wCategory { get; set; }
        public string wType { get; set; }
        public string wRefTable { get; set; }
        public byte[] wByteFile { get; set; }
        public string wFileExt { get; set; }
        public string wFileName { get; set; }

        public string wRefNo { get; set; }

        public FileType pShowType { get; set; }
        public List<byte[]> pAllByteFiles { get; set; }

        public string pPhotoGuid { get; set; }

        public List<GetDocumentByCategoryTypeResult> wDocumentByCategoryTypeLst { get; set; }

        //public List<byte[]> wIDPhotoList { get; set; }

        //public List<byte[]> wPassportPhotoList { get; set; }

        //public List<byte[]> wAgentPhotoList { get; set; }

        //public List<byte[]> wApplicationList { get; set; }

        //public List<byte[]> wSignatureList { get; set; }

        public int pCurrentPosition { get; set; }

        public bool pIsShowAddCommand { get; set; }
        public bool pIsShowDelCommand { get; set; }
        public bool pIsSUNERPDB { get; set; }
    }
}
