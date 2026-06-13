package fx

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"sync"
	"time"
)

const nbuUSDURL = "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?valcode=USD&json"

// Service returns USD→UAH rate from NBU with in-memory cache.
type Service struct {
	client *http.Client
	ttl    time.Duration

	mu      sync.RWMutex
	rate    float64
	updated time.Time
}

func New() *Service {
	return &Service{
		client: &http.Client{Timeout: 8 * time.Second},
		ttl:    6 * time.Hour,
	}
}

type Quote struct {
	Rate      float64
	UpdatedAt time.Time
}

func (s *Service) USDToUAH(ctx context.Context) (Quote, error) {
	s.mu.RLock()
	if s.rate > 0 && time.Since(s.updated) < s.ttl {
		q := Quote{Rate: s.rate, UpdatedAt: s.updated}
		s.mu.RUnlock()
		return q, nil
	}
	s.mu.RUnlock()

	rate, err := s.fetchNBU(ctx)
	if err != nil {
		s.mu.RLock()
		defer s.mu.RUnlock()
		if s.rate > 0 {
			return Quote{Rate: s.rate, UpdatedAt: s.updated}, nil
		}
		return Quote{}, err
	}

	now := time.Now().UTC()
	s.mu.Lock()
	s.rate = rate
	s.updated = now
	s.mu.Unlock()

	return Quote{Rate: rate, UpdatedAt: now}, nil
}

type nbuRow struct {
	Rate float64 `json:"rate"`
}

func (s *Service) fetchNBU(ctx context.Context) (float64, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, nbuUSDURL, nil)
	if err != nil {
		return 0, err
	}

	res, err := s.client.Do(req)
	if err != nil {
		return 0, err
	}
	defer res.Body.Close()

	if res.StatusCode != http.StatusOK {
		return 0, fmt.Errorf("nbu status %d", res.StatusCode)
	}

	var rows []nbuRow
	if err := json.NewDecoder(res.Body).Decode(&rows); err != nil {
		return 0, err
	}
	if len(rows) == 0 || rows[0].Rate <= 0 {
		return 0, fmt.Errorf("nbu returned no rate")
	}
	return rows[0].Rate, nil
}
