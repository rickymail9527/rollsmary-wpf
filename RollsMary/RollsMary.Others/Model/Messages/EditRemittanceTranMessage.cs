using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Others.OthersService;
using RollsMary.Share.Models;

namespace RollsMary.Others.Model{
    public class EditRemittanceTranMessage : ModelBase{
        public long RowId { get; set; }

        public char pActionType { get; set; }

        public long pUpdBy { get; set; }

        public long pAuthBy { get; set; }

        public bool Editable { get; set; }

    }
}
