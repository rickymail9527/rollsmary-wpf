using System;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        private byte[] _byteFile;
        public void Upload() {

        }

        private void GetDownloadFile(string pAgentCodeIn, long pRowID) {
            BaseRepository _repository = new BaseRepository();
            GetDocumentByRowIDRp rp = _repository.GetDocumentByRowID(new GetDocumentByRowIDRt() { pAgentCodeIn = pAgentCodeIn, pRowID = pRowID});
           _byteFile = rp.wByteFileLst[0];
        }

        public byte[] Download(string pAgentCodeIn, long pRowID) {
            GetDownloadFile(pAgentCodeIn, pRowID);

            return _byteFile;
        }
    }
}