using RollsMary.Operate.OperateDbService;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace RollsMary.Operate.Model {
    public class EditOperateTranCompMessage : ModelBase {
        public ObservableCollection<GetOperateCompLstResult> RtnOperateCompLstResult;
    }
}
