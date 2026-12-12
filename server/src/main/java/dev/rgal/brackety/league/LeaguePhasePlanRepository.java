package dev.rgal.brackety.league;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

interface LeaguePhasePlanRepository extends JpaRepository<LeaguePhasePlan, LeaguePhasePlan.Key> {

    List<LeaguePhasePlan> findByLeagueIdOrderByNumber(UUID leagueId);

    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query("delete from LeaguePhasePlan p where p.leagueId = :leagueId")
    void deleteByLeague(UUID leagueId);
}
