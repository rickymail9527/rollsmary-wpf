using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Store.StoreService;
using RollsMary.Share.Models;

namespace RollsMary.Store.Model {
    public class EditChipTranMessage : ModelBase {
        public long RowId { get; set; }

        public char pActionType { get; set; }

        public string pTableName { get; set; }
    }
}
