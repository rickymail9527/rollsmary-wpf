using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class UploadSUNERPFileModel : ModelBase {
        public long RowID { get; set; }
        public string RefRID { get; set; }
        public string DocDesc { get; set; }

        public char _RecStatus = 'A';
        public char RecStatus { get { return _RecStatus; } set { _RecStatus = value; } }
        public string File { get; set; }
        public string Category { get; set; }
        public string DocType { get; set; }
        public string RefTable { get; set; }
        public byte[] ByteFile { get; set; }
        public string FileExt { get; set; }
        public string FileName { get; set; }

        public string RefNo { get; set; }

        public FileType pShowType { get; set; }
        public List<byte[]> pAllByteFiles { get; set; }

        public string pPhotoGuid { get; set; }

        public List<GetDocumentByCategoryDocTypeResult> DocumentByCategoryTypeLst { get; set; }



        public int pCurrentPosition { get; set; }

        public bool pIsShowAddCommand { get; set; }
        public bool pIsShowDelCommand { get; set; }
    }
}
