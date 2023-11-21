using System.ComponentModel;
using RollsMary.Share.Global;
using RollsMary.Operate.OperateDbService;
using RollsMary.Share.Models;

namespace RollsMary.Operate.Model {

    public class ShiftUserModel : ModelBase {
        public OP_GetAllShiftUserResult ShiftUserData { get; set; }
    }
}