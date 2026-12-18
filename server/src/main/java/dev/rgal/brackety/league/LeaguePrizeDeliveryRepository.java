package dev.rgal.brackety.league;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface LeaguePrizeDeliveryRepository extends JpaRepository<LeaguePrizeDelivery, LeaguePrizeDelivery.Key> {

    List<LeaguePrizeDelivery> findByLeagueId(UUID leagueId);
}
