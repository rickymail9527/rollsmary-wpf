using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Ops.Tw.Models.RollexSvc;

namespace RollsMary.Ops.Tw.Models {
    public interface IUserModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {
        Task<GetUserLstRp> GetUserLstRp(UserListRt rt);
        Task<ActionCodeRp> CreateUpdUserAsync(CreateUsrRt rt);
        Task<CheckBoolRp> CheckPwdExpiryDate(OnlyBaseRt rt);
        Task<GetUserRp> GetUserByUserId(OnlyBaseRt rt);
        Task<ActionCodeRp> UpdExpiryPwd(UpdExpiryDateRt rt);
    }
}
