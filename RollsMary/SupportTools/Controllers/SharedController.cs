using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using RollexSupportTools.Models;
using RollexSupportTools.Helpers;

namespace RollexSupportTools.Controllers
{
    public class SharedController : Controller
    {
        // GET: Shared
        public ActionResult Create()
        {
            List<string> _dbList = new List<string>();
            _dbList.Add(Utils.DatabaseName.ROLLEX_CALI);
            _dbList.Add(Utils.DatabaseName.ROLLEX_SUNCITY);

            //var model = _dbList.Select(x=> new DatabaseConnectModel());
            //IList<DatabaseConnectModel> _databaseConnectModel = new List<DatabaseConnectModel>();

            //_databaseConnectModel = model.ToList();

            var model = new DatabaseConnectModel {
                ID = 1,
                wName = new SelectList(_dbList,"Name")
            };

            return View(model);
        }
    }
}