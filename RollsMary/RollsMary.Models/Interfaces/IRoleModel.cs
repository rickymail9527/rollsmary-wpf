using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {
    public interface IRoleModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {
        Task<GetRoleLstRp> GetRoleLstRp(RoleListRt rt);
        Task<NewRowRp> CreateUpdRolePrg(CreateRoleRt rt);
        Task<CloneRoleRp> CloneRoleAndRoleProg(RoleRt rt);
        Task<GetRoleProgRp> GetRoleProg(RoleProgRt rt);
        Task<OnlyMsgRp> DeleteRole(RoleProgRt rt);
        Task<GetMenuRp> GetMenu(GetMenuRt rt);
    }
}
