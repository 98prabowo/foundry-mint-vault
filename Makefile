.PHONY: run dry-run size

ifeq (,$(wildcard ./.env))
  $(error .env file not found! Please create one.)
else
  include .env
  export $(shell sed 's/=.*//' .env)
endif

run:
	@clear
	@forge script script/Vault.s.sol \
		--rpc-url $(RPC_URL) \
		--broadcast -vvv \
		--verify \
		--etherscan-api-key $(API_KEY)

dry-run:
	@clear
	@forge script script/Vault.s.sol \
		--rpc-url $(RPC_URL) -vvv

size:
	@clear
	@forge build --sizes
