echo '------------------------'
echo 'Start Build'
echo ''

yarn run build --release

echo '------------------------'
echo 'Start Build docker'
echo ''

docker build . -t scservice:$1
docker save -o ./docker_image/scservice-$1 scservice:$1

echo '------------------------'
echo 'Start Copy File'
echo ''

cd 'C:\Program Files\PuTTY'
# pscp -pw 'SaLZ8\u_' 'C:\Project\Rollsmary_Live\rollsmary\RollsMary\RollsMary.Web\RollsMary.Web.SCService\docker_image\scservice' acs.admin@10.0.8.81:/home/acs.admin/dockerimages/scservice-$1
pscp -pw 'ET~\0m|y' 'C:\Project\Rollsmary_Live\rollsmary\RollsMary\RollsMary.Web\RollsMary.Web.SCService\docker_image\scservice-'$1 acs.admin@10.0.9.14:/home/acs.admin/dockerimages/scservice-$1
cd 'C:\Project\Rollsmary_Live\rollsmary\RollsMary\RollsMary.Web\RollsMary.Web.SCService'

echo ''
echo 'Done'