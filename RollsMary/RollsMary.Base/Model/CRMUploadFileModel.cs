using RollsMary.Share.Models;
using System.Collections.Generic;
using RollsMary.Share.Global.Constants;
using RollsMary.Base.BaseService;
using System.Collections.ObjectModel;
using System;

namespace RollsMary.Base.Model {
    public class CRMUploadFileModel : ModelBase {
        public long RowID { get; set; }
        public string wRefRID { get; set; }
        public string wDesc { get; set; }

        public char _wStatus = 'A';
        public char wStatus { get { return _wStatus; } set { _wStatus = value; } }
        public string wFile { get; set; }
        public string wCategory { get; set; }
        public string wType { get; set; }
        public string wRefTable { get; set; }
        public long wDocumentRid { get; set; }
        public byte[] wByteFile { get; set; }
        public string wFileExt { get; set; }
        public string wFileName { get; set; }
        public DateTime wCompleteDt { get; set; }
        public long wAccompaniedBy { get; set; }
        public string wRefNo { get; set; }

        public ObservableCollection<Option> pShowType { get; set; }
        public List<byte[]> pAllByteFiles { get; set; }

        public List<GetDocumentByCategoryTypeResult> wDocumentByCategoryTypeLst { get; set; }

        public int pCurrentPosition { get; set; }

        public bool pIsShowAddCommand { get; set; }
        public bool pIsShowDelCommand { get; set; }

    }
}
