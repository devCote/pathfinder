<?php

/**
 * Created by PhpStorm.
 * User: Exodus
 * Date: 25.06.2016
 * Time: 14:59
 */

namespace Exodus4D\Pathfinder\Cron;

use Exodus4D\Pathfinder\Data\Filesystem\Search;

class Cache extends AbstractCron
{
    /**
     * log text
     */
    public const LOG_TEXT                          = ', size [%\'_10s] byte, not writable [%\'_10s] files, errors [%\'_10s]';

    /**
     * default max expire for files (seconds)
     */
    public const CACHE_EXPIRE_MAX                  = 864000;

    /**
     * @param \Base $f3
     * @return int
     */
    protected function getExpireMaxTime(\Base $f3): int
    {
        $expireTime =  (int)$f3->get('PATHFINDER.CACHE.EXPIRE_MAX');
        return ($expireTime >= 0) ? $expireTime : self::CACHE_EXPIRE_MAX;
    }

    /**
     * clear expired cached files
     * >> php index.php "/cron/deleteExpiredCacheData"
     * @param \Base $f3
     */
    public function deleteExpiredCacheData(\Base $f3)
    {
        $this->logStart(__FUNCTION__);
        // В ArrayAdapter ничего чистить не нужно
        $this->logEnd(__FUNCTION__, 0, 0, 0, 0, 'In-memory cache, no files to delete');
    }
}
