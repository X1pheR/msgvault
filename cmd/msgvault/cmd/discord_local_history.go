package cmd

import (
	"encoding/json/jsontext"
	"encoding/json/v2"
	"errors"
	"fmt"

	"github.com/spf13/cobra"
)

// newDiscordLocalHistoryCmd opens only local read-only archive state.
func newDiscordLocalHistoryCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "discord-message-history <source-identifier> <message-id>",
		Short: "Read locally observed Discord message versions",
		Args:  cobra.ExactArgs(2),
		RunE: func(cmd *cobra.Command, args []string) error {
			state := invocationFromContext(cmd.Context())
			if isAgentMode(state) {
				return errors.New("local observation history requires owner access")
			}
			st, cleanup, err := openReadOnlyStoreForInvocation(cmd.Context(), state)
			if err != nil {
				return fmt.Errorf("open local archive: %w", err)
			}
			defer cleanup()
			versions, err := st.DiscordLocalVersionsByIdentifier(args[0], args[1])
			if err != nil {
				return err
			}
			return json.MarshalEncode(jsontext.NewEncoder(cmd.OutOrStdout()), versions)
		},
	}
}

func init() { rootCmd.AddCommand(newDiscordLocalHistoryCmd()) }
