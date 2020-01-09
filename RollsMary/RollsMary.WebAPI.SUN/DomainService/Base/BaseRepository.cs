using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Global;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
namespace RollsMary.WebAPI.SUN.DomainService.Base
{
    public abstract class BaseRepository
    {
        protected T RetrieveDataFromRollsMary<T>(Func<SUNCRMDataContext, T> logic)
        {
            using (SUNCRMDataContext dc = new SUNCRMDataContext(DBConnections.ROLLSMARY_API_READONLY_CONNECTION))
            {
                return logic(dc);
            }
        }

        protected T WriteDataToRollsMary<T>(Func<SUNCRMDataContext, T> logic)
        {
            using (SUNCRMDataContext dc = new SUNCRMDataContext(DBConnections.ROLLSMARY_WRITE_CONNECTION))
            {
                return logic(dc);
            }
        }

        protected T RetrieveDataFromRollsMaryDoc<T>(Func<SUNCRMDataContext, T> logic)
        {
            using (SUNCRMDataContext dc = new SUNCRMDataContext(DBConnections.ROLLSMARY_DOC_API_READONLY_CONNECTION))
            {
                return logic(dc);
            }
        }

        protected T RetrieveDataFromSUNERP<T>(Func<SUN_SUNERPDataContext, T> logic)
        {
            using (SUN_SUNERPDataContext dc = new SUN_SUNERPDataContext(DBConnections.SUNERP_API_READONLY_CONNECTION))
            {
                return logic(dc);
            }
        }

        protected T WriteDataToSUNERP<T>(Func<SUN_SUNERPDataContext, T> logic)
        {
            using (SUN_SUNERPDataContext dc = new SUN_SUNERPDataContext(DBConnections.SUNERP_WRITE_CONNECTION))
            {
                return logic(dc);
            }
        }
    }
}